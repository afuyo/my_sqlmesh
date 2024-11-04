package checks

import (
    "fmt"

    "golinters/models"
)

// CheckFromSubscriptionEmpty checks if 'fromSubscription' is empty in the YAML.
func CheckFromSubscriptionEmpty(flink models.Flink, _ interface{}) error {
    if len(flink.Spec.Topics.FromSubscription) > 0 {
        return fmt.Errorf("FromSubscription field is not empty.\nAdd the KADL topics to avro list instead")
    }
    return nil
}
