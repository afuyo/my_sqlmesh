package models

type Flink struct {
    Kind string `yaml:"kind"` // Check this field for "Flink"
    Spec struct {
        Topics struct {
            Avro []struct {
                Name string `yaml:"name"`
            } `yaml:"avro"`
            FromSubscription []struct {
                Name string `yaml:"name"`
            } `yaml:"fromSubscription"`
        } `yaml:"topics"`
    } `yaml:"spec"`
}
