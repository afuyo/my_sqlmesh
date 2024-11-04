package checks

import (
	"fmt"

	"golinters/models"
)

// CheckUniqueAvroNames ensures Avro names are globally unique across all files.
func CheckUniqueAvroNames(flink models.Flink, context interface{}) error {
	// Type assertion to access the context map
	contextMap := context.(map[string]bool)
	errs := []error{}
	// Check for uniqueness of Avro Names
	for _, avro := range flink.Spec.Topics.Avro {
		if _, exists := contextMap[avro.Name]; exists {
			errs = append(errs, fmt.Errorf("%s\n", avro.Name))
		}
		contextMap[avro.Name] = true
	}
	if len(errs) > 0 {
		return fmt.Errorf("Error(s) found in Avro topics: %v", errs)
	}
	return nil
}
