# Highly Available Web Application on AWS

A web server running in two Availability Zones behind an Application Load Balancer, managed by an Auto Scaling group. Built in the AWS console in the Mumbai region (ap-south-1).

**Services:** VPC, EC2, Application Load Balancer, Auto Scaling, NAT Gateway, IAM

## Architecture

```
Internet
   |
Application Load Balancer     (public-1, public-2)
   |
EC2 instances, Auto Scaling   (private-1, private-2)
   |
NAT Gateway -> Internet       (outbound only, in a public subnet)
```

## 1. Network

VPC `ha-VPC` (`10.0.0.0/16`) has four subnets across two Availability Zones.

| Subnet | CIDR | Zone | Route table |
|---|---|---|---|
| public-1 | 10.0.1.0/24 | ap-south-1a | public-rt -> Internet Gateway |
| public-2 | 10.0.2.0/24 | ap-south-1b | public-rt -> Internet Gateway |
| private-1 | 10.0.3.0/24 | ap-south-1a | private-rt -> NAT Gateway |
| private-2 | 10.0.4.0/24 | ap-south-1b | private-rt -> NAT Gateway |

![VPC resource map](screenshots/01-vpc-resource-map.png)

## 2. Security

- `alb-sg`: allows HTTP (port 80) from anywhere.
- `ec2-sg`: allows HTTP only from `alb-sg`.
- The web servers are in private subnets.

## 3. Servers and scaling

The launch template uses Amazon Linux 2023 on t3.micro and runs [`user-data.sh`](user-data.sh) at first boot to install Apache and publish the server's hostname.

The Auto Scaling group `MyProjectASG` runs 2 instances (minimum 2, maximum 4) with a target tracking policy of 50% average CPU.

## 4. Results

### Both targets are healthy

The target group has one healthy instance in each Availability Zone.

![Healthy targets](screenshots/02-healthy-targets.png)

### Traffic is shared between servers

The same load balancer address returns a page from a different server after a refresh.

A server in private-2 (`10.0.4.79`):

![First server](screenshots/03-server-one.png)

A server in private-1 (`10.0.3.206`):

![Second server](screenshots/04-server-two.png)

### Instances are launched automatically

The Auto Scaling group launched both instances itself to reach the desired capacity of 2.

![Scaling activity](screenshots/05-scaling-activity.png)

## What I learned

- A subnet is public only if its route table sends internet traffic to an Internet Gateway. The load balancer setup warned that this route was missing until it was added.
- Private servers need a NAT Gateway to download packages.

## Possible improvements

- Add HTTPS with an ACM certificate.
- Use a NAT Gateway in each Availability Zone.
- Create the infrastructure with Terraform or CloudFormation.


## Author

**Vigneshwar** Talla – https://github.com/tallavigneshwar

## License

This project is open source and available under the [MIT License](LICENSE).
