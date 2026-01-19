import Iyzipay from 'iyzipay';

export class IyzicoClient {
    private iyzipay: any;

    constructor(apiKey: string, secretKey: string, baseUrl: string = 'https://sandbox-api.iyzipay.com') {
        this.iyzipay = new Iyzipay({
            apiKey: apiKey,
            secretKey: secretKey,
            uri: baseUrl
        });
    }

    /**
     * Creates a checkout form initialization request
     */
    async createCheckoutFormInitialize(request: any): Promise<any> {
        return new Promise((resolve, reject) => {
            this.iyzipay.checkoutFormInitialize.create(request, (err: any, result: any) => {
                if (err) {
                    reject(err);
                } else {
                    resolve(result);
                }
            });
        });
    }

    /**
     * Retrieves the result of a checkout form payment
     */
    async retrieveCheckoutForm(token: string): Promise<any> {
        return new Promise((resolve, reject) => {
            this.iyzipay.checkoutForm.retrieve({
                token: token
            }, (err: any, result: any) => {
                if (err) {
                    reject(err);
                } else {
                    resolve(result);
                }
            });
        });
    }
}
