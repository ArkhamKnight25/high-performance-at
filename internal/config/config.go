package config

import (
	"time"

	"github.com/kelseyhightower/envconfig"
)

type Broker struct {
	HTTPAddr  string `envconfig:"BROKER_HTTP_ADDR" default:":8080"`
	LogLevel  string `envconfig:"BROKER_LOG_LEVEL" default:"info"`
	DBDSN     string `envconfig:"DB_DSN" required:"true"`
	KafkaBrokers       []string `envconfig:"KAFKA_BROKERS" required:"true"`
	ProvisioningTopic  string   `envconfig:"KAFKA_TOPIC_PROVISIONING" default:"provisioning.tasks"`
	PrometheusAddr     string   `envconfig:"PROMETHEUS_ADDR" default:":9100"`
}

type Worker struct {
	DBDSN              string        `envconfig:"DB_DSN" required:"true"`
	KafkaBrokers       []string      `envconfig:"KAFKA_BROKERS" required:"true"`
	ProvisioningTopic  string        `envconfig:"KAFKA_TOPIC_PROVISIONING" default:"provisioning.tasks"`
	ConsumerGroup      string        `envconfig:"KAFKA_CONSUMER_GROUP" default:"worker"`
	MaxRetries         int           `envconfig:"WORKER_MAX_RETRIES" default:"5"`
	BackoffBase        time.Duration `envconfig:"WORKER_BACKOFF_BASE" default:"1s"`
	PrometheusAddr     string        `envconfig:"PROMETHEUS_ADDR" default:":9101"`
}

type ControlPlane struct {
	DBDSN          string        `envconfig:"DB_DSN" required:"true"`
	GRPCAddr       string        `envconfig:"XDS_GRPC_ADDR" default:":18000"`
	PollInterval   time.Duration `envconfig:"XDS_POLL_INTERVAL" default:"5s"`
	PrometheusAddr string        `envconfig:"PROMETHEUS_ADDR" default:":9102"`
}

func LoadBroker() (Broker, error) {
	var c Broker
	return c, envconfig.Process("", &c)
}

func LoadWorker() (Worker, error) {
	var c Worker
	return c, envconfig.Process("", &c)
}

func LoadControlPlane() (ControlPlane, error) {
	var c ControlPlane
	return c, envconfig.Process("", &c)
}
