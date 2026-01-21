#!/bin/bash 

echo "~~~~~ MY SALON ~~~~~"
echo ""
echo "Welcome to My Salon, how can I help you?"
echo ""

display_services() {
    services=$(psql --username=freecodecamp --dbname=salon -t -c "SELECT service_id, name FROM services ORDER BY service_id;")
    
    echo "$services" | while IFS='|' read -r service_id name; do
        service_id=$(echo "$service_id" | xargs)
        name=$(echo "$name" | xargs)
        echo "$service_id) $name"
    done
}

while true; do
    # Display services
    display_services
    
    # Get service selection - FIXED: using exact variable name
    echo ""
    read SERVICE_ID_SELECTED
    
    # Check if service exists
    service_exists=$(psql --username=freecodecamp --dbname=salon -t -c "SELECT COUNT(*) FROM services WHERE service_id = $SERVICE_ID_SELECTED;" | xargs)
    
    if [[ $service_exists -eq 0 ]]; then
        echo ""
        echo "I could not find that service. What would you like today?"
        echo ""
        continue
    fi
    
    # Get service name for later use
    service_name=$(psql --username=freecodecamp --dbname=salon -t -c "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED;" | xargs)
    
    # Get phone number - FIXED: using exact variable name
    echo ""
    echo "What's your phone number?"
    read CUSTOMER_PHONE
    
    # Check if customer exists
    customer_exists=$(psql --username=freecodecamp --dbname=salon -t -c "SELECT COUNT(*) FROM customers WHERE phone = '$CUSTOMER_PHONE';" | xargs)
    
    if [[ $customer_exists -eq 0 ]]; then
        # New customer - get name - FIXED: using exact variable name
        echo ""
        echo "I don't have a record for that phone number, what's your name?"
        read CUSTOMER_NAME
        
        # Insert new customer
        psql --username=freecodecamp --dbname=salon -c "INSERT INTO customers (phone, name) VALUES ('$CUSTOMER_PHONE', '$CUSTOMER_NAME');" > /dev/null
    else
        # Existing customer - get their name - FIXED: using exact variable name
        CUSTOMER_NAME=$(psql --username=freecodecamp --dbname=salon -t -c "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE';" | xargs)
    fi
    
    # Get appointment time - FIXED: using exact variable name
    echo ""
    echo "What time would you like your $service_name, $CUSTOMER_NAME?"
    read SERVICE_TIME
    
    # Get customer_id
    customer_id=$(psql --username=freecodecamp --dbname=salon -t -c "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE';" | xargs)
    
    # Insert appointment
    psql --username=freecodecamp --dbname=salon -c "INSERT INTO appointments (customer_id, service_id, time) VALUES ($customer_id, $SERVICE_ID_SELECTED, '$SERVICE_TIME');" > /dev/null
    
    # Display confirmation message
    echo ""
    echo "I have put you down for a $service_name at $SERVICE_TIME, $CUSTOMER_NAME."
    echo ""
    
    # Exit the script
    break
done