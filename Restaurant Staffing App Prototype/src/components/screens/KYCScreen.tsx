import React, { useContext } from 'react';
import { NavigationContext } from '../../App';
import { ArrowLeft, Upload, CheckCircle, Clock } from 'lucide-react';

export default function KYCScreen() {
  const { goBack } = useContext(NavigationContext);

  const documents = [
    {
      name: 'Business License',
      status: 'verified',
      uploadedDate: 'Dec 15, 2024',
    },
    {
      name: 'Tax ID Document',
      status: 'verified',
      uploadedDate: 'Dec 15, 2024',
    },
    {
      name: 'Proof of Address',
      status: 'pending',
      uploadedDate: 'Dec 20, 2024',
    },
  ];

  return (
    <div className="h-full w-full bg-gray-50 flex flex-col">
      {/* Header */}
      <div className="bg-white px-6 pt-12 pb-6 flex items-center gap-4">
        <button
          onClick={goBack}
          className="w-10 h-10 flex items-center justify-center active:scale-95 transition-transform"
        >
          <ArrowLeft className="w-6 h-6 text-[#2D2D2D]" />
        </button>
        <h1 className="text-[#2D2D2D] text-2xl">
          KYC Verification
        </h1>
      </div>

      {/* Content */}
      <div className="flex-1 overflow-y-auto px-6 py-4">
        {/* Status Card */}
        <div className="bg-gradient-to-br from-green-500 to-green-600 rounded-2xl p-6 text-white mb-6">
          <div className="flex items-center gap-3 mb-3">
            <div className="w-12 h-12 bg-white/20 rounded-xl flex items-center justify-center">
              <CheckCircle className="w-6 h-6" />
            </div>
            <div>
              <h3 className="mb-1">Verified Account</h3>
              <p className="text-sm text-white/80">Your restaurant is verified</p>
            </div>
          </div>
        </div>

        {/* Documents List */}
        <div className="mb-6">
          <h3 className="text-[#2D2D2D] mb-4">
            Uploaded Documents
          </h3>
          <div className="space-y-3">
            {documents.map((doc, index) => (
              <div
                key={index}
                className="bg-white rounded-2xl p-4 border border-gray-200"
              >
                <div className="flex items-center justify-between mb-2">
                  <h4 className="text-[#2D2D2D]">
                    {doc.name}
                  </h4>
                  {doc.status === 'verified' ? (
                    <span className="text-xs bg-green-50 text-green-700 px-3 py-1 rounded-full flex items-center gap-1">
                      <CheckCircle className="w-3 h-3" />
                      Verified
                    </span>
                  ) : (
                    <span className="text-xs bg-[#FFF4ED] text-[#BF5700] px-3 py-1 rounded-full flex items-center gap-1">
                      <Clock className="w-3 h-3" />
                      Pending
                    </span>
                  )}
                </div>
                <p className="text-sm text-gray-600">Uploaded on {doc.uploadedDate}</p>
              </div>
            ))}
          </div>
        </div>

        {/* Upload New Document */}
        <div className="bg-white rounded-2xl p-6 border border-gray-200">
          <h3 className="text-[#2D2D2D] mb-4">
            Upload New Document
          </h3>
          <div className="border-2 border-dashed border-gray-300 rounded-2xl p-8 text-center">
            <div className="w-16 h-16 bg-gray-50 rounded-full flex items-center justify-center mx-auto mb-4">
              <Upload className="w-8 h-8 text-gray-400" />
            </div>
            <p className="text-[#2D2D2D] mb-2">
              Upload Document
            </p>
            <p className="text-sm text-gray-600 mb-4">
              PDF, JPG or PNG • Max 10MB
            </p>
            <button className="bg-[#BF5700] text-white px-6 py-3 rounded-xl active:scale-95 transition-transform">
              Choose File
            </button>
          </div>
        </div>

        {/* Info */}
        <div className="bg-blue-50 border border-blue-200 rounded-2xl p-4 mt-6">
          <p className="text-sm text-blue-900">
            <strong>Note:</strong> All documents are securely stored and encrypted. Verification typically takes 1-2 business days.
          </p>
        </div>
      </div>
    </div>
  );
}
